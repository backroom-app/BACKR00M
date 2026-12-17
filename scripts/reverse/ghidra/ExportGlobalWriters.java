// Exports Ghidra's decompiled C for every function that writes one of the given globals
// (the swift_once initializers of Music.app's lazy constants), plus the raw bytes at each
// global. Each global goes to OUT_DIR/<address>.c.
//
//   analyzeHeadless <proj-dir> <proj-name> -process <program> -noanalysis \
//     -scriptPath scripts/reverse/ghidra -postScript ExportGlobalWriters.java <OUT_DIR> <addr> [<addr> ...]
//@category Backroom
import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileOptions;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.symbol.Reference;

import java.io.File;
import java.io.PrintWriter;
import java.nio.charset.StandardCharsets;
import java.util.LinkedHashSet;
import java.util.Set;

public class ExportGlobalWriters extends GhidraScript {

    @Override
    protected void run() throws Exception {
        String[] args = getScriptArgs();
        File out = new File(args[0]);
        out.mkdirs();
        DecompInterface decomp = new DecompInterface();
        decomp.setOptions(new DecompileOptions());
        decomp.openProgram(currentProgram);
        for (int i = 1; i < args.length; i++) {
            Address at = toAddr(args[i]);
            Set<Function> writers = new LinkedHashSet<>();
            Set<Function> readers = new LinkedHashSet<>();
            for (Reference r : getReferencesTo(at)) {
                Function f = getFunctionContaining(r.getFromAddress());
                if (f == null) continue;
                if (r.getReferenceType().isWrite()) writers.add(f); else readers.add(f);
            }
            try (PrintWriter w = new PrintWriter(new File(out, args[i] + ".c"), StandardCharsets.UTF_8)) {
                byte[] bytes = new byte[32];
                try { currentProgram.getMemory().getBytes(at, bytes); } catch (Exception e) { bytes = new byte[0]; }
                StringBuilder hex = new StringBuilder();
                for (byte b : bytes) hex.append(String.format("%02x ", b));
                w.println("// global " + args[i] + " bytes: " + hex);
                w.println("// readers: " + readers.stream().map(f -> f.getName() + "@" + f.getEntryPoint()).toList());
                for (Function f : writers) {
                    DecompileResults res = decomp.decompileFunction(f, 120, monitor);
                    w.println("// writer " + f.getName(true) + " @ " + f.getEntryPoint());
                    w.println(res.decompileCompleted() ? res.getDecompiledFunction().getC() : "// decompile failed");
                }
            }
            println(args[i] + ": " + writers.size() + " writers, " + readers.size() + " readers");
        }
        decomp.dispose();
    }
}
