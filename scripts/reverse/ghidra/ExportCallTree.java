// Exports Ghidra's decompiled C for a set of classes and the unnamed functions they reach.
//
// Seeds: every function whose namespace (Objective-C class, as Ghidra names it from the
// method lists) or own name matches SEED_REGEX. From the seeds it follows calls DEPTH levels
// into functions that live inside this binary (stubs into Apple's libraries are not followed;
// they are listed as calls). Each function goes to OUT_DIR/<address>.c, with its name, who in
// the set calls it and what it calls; OUT_DIR/index.tsv lists them all.
//
// Run (headless, after analysis):
//   analyzeHeadless <proj-dir> <proj-name> -process <program> -noanalysis \
//     -scriptPath scripts/reverse/ghidra -postScript ExportCallTree.java <OUT_DIR> <SEED_REGEX> [DEPTH]
//@category Backroom
import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileOptions;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.FunctionManager;
import ghidra.program.model.mem.MemoryBlock;

import java.io.File;
import java.io.PrintWriter;
import java.nio.charset.StandardCharsets;
import java.util.*;
import java.util.regex.Pattern;

public class ExportCallTree extends GhidraScript {

    @Override
    protected void run() throws Exception {
        String[] args = getScriptArgs();
        if (args.length < 2) {
            printerr("usage: ExportCallTree.java <OUT_DIR> <SEED_REGEX> [DEPTH]");
            return;
        }
        File out = new File(args[0]);
        out.mkdirs();
        Pattern seed = Pattern.compile(args[1]);
        int depth = args.length > 2 ? Integer.parseInt(args[2]) : 2;

        FunctionManager fm = currentProgram.getFunctionManager();
        Map<Function, Integer> level = new LinkedHashMap<>();
        Map<Function, Set<String>> callers = new HashMap<>();
        Deque<Function> queue = new ArrayDeque<>();
        for (Function f : fm.getFunctions(true)) {
            if (monitor.isCancelled()) return;
            String ns = f.getParentNamespace() == null ? "" : f.getParentNamespace().getName(true);
            if (seed.matcher(ns).find() || seed.matcher(f.getName()).find()) {
                level.put(f, 0);
                queue.add(f);
            }
        }
        println("seeds: " + level.size());

        while (!queue.isEmpty()) {
            Function f = queue.poll();
            int l = level.get(f);
            if (l >= depth) continue;
            for (Function c : f.getCalledFunctions(monitor)) {
                if (!isLocalCode(c)) continue;
                callers.computeIfAbsent(c, k -> new TreeSet<>()).add(label(f));
                if (!level.containsKey(c)) {
                    level.put(c, l + 1);
                    queue.add(c);
                }
            }
        }
        println("functions to export: " + level.size());

        DecompInterface dec = new DecompInterface();
        DecompileOptions opts = new DecompileOptions();
        dec.setOptions(opts);
        dec.toggleCCode(true);
        dec.openProgram(currentProgram);

        try (PrintWriter index = new PrintWriter(new File(out, "index.tsv"), StandardCharsets.UTF_8)) {
            index.println("address\tlevel\tname\tsize\tcallers");
            int done = 0;
            for (Map.Entry<Function, Integer> e : level.entrySet()) {
                if (monitor.isCancelled()) break;
                Function f = e.getKey();
                String addr = f.getEntryPoint().toString();
                File file = new File(out, addr + ".c");
                Set<String> by = callers.getOrDefault(f, Collections.emptySet());
                index.println(addr + "\t" + e.getValue() + "\t" + label(f) + "\t" + f.getBody().getNumAddresses()
                        + "\t" + String.join(",", by));
                if (file.exists()) { done++; continue; }
                DecompileResults r = dec.decompileFunction(f, 120, monitor);
                try (PrintWriter w = new PrintWriter(file, StandardCharsets.UTF_8)) {
                    w.println("// " + label(f) + " @ 0x" + addr + "  (level " + e.getValue() + ")");
                    if (!by.isEmpty()) w.println("// called by: " + String.join(", ", by));
                    List<String> calls = new ArrayList<>();
                    for (Function c : f.getCalledFunctions(monitor)) calls.add(label(c));
                    Collections.sort(calls);
                    if (!calls.isEmpty()) w.println("// calls: " + String.join(", ", calls));
                    w.println();
                    if (r != null && r.decompileCompleted()) w.println(r.getDecompiledFunction().getC());
                    else w.println("// decompile failed: " + (r == null ? "null" : r.getErrorMessage()));
                }
                if (++done % 200 == 0) println("exported " + done + "/" + level.size());
            }
        }
        dec.dispose();
        println("done: " + out);
    }

    private boolean isLocalCode(Function f) {
        if (f.isExternal() || f.isThunk()) return false;
        MemoryBlock b = currentProgram.getMemory().getBlock(f.getEntryPoint());
        return b != null && b.getName().equals("__text");
    }

    private String label(Function f) {
        String ns = f.getParentNamespace() == null || f.getParentNamespace().isGlobal()
                ? "" : f.getParentNamespace().getName(true) + "::";
        return ns + f.getName();
    }
}
