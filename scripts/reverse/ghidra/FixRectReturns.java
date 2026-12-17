//@category Backroom
import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileOptions;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.data.*;
import ghidra.program.model.lang.Register;
import ghidra.program.model.listing.*;
import ghidra.program.model.symbol.SourceType;
import ghidra.program.model.symbol.Reference;

import java.io.File;
import java.io.PrintWriter;
import java.nio.charset.StandardCharsets;
import java.util.*;

public class FixRectReturns extends GhidraScript {

    DataType dbl = DoubleDataType.dataType;
    DataType ptr = PointerDataType.dataType;
    DataType lng = LongLongDataType.dataType;
    DataType rect;
    DataType size;
    DataType insets;

    DataType struct(String name, String... fields) {
        DataTypeManager dtm = currentProgram.getDataTypeManager();
        StructureDataType s = new StructureDataType(new CategoryPath("/Backroom"), name, 0, dtm);
        for (String f : fields) s.add(dbl, 8, f, null);
        return dtm.addDataType(s, DataTypeConflictHandler.REPLACE_HANDLER);
    }

    Register reg(String n) { return currentProgram.getRegister(n); }

    VariableStorage regs(String... names) throws Exception {
        Register[] r = new Register[names.length];
        for (int i = 0; i < names.length; i++) r[names.length - 1 - i] = reg(names[i]);
        return new VariableStorage(currentProgram, r);
    }

    VariableStorage stack(int offset, int len) throws Exception {
        return new VariableStorage(currentProgram, offset, len);
    }

    void sig(Function f, DataType ret, String[] retRegs, Object[][] params) throws Exception {
        List<Variable> ps = new ArrayList<>();
        for (Object[] p : params) {
            VariableStorage st = p[2] instanceof Integer ? stack((Integer) p[2], ((DataType) p[1]).getLength()) : regs(((String) p[2]).split(","));
            ps.add(new ParameterImpl((String) p[0], (DataType) p[1], st, currentProgram));
        }
        f.setCustomVariableStorage(true);
        f.replaceParameters(ps, Function.FunctionUpdateType.CUSTOM_STORAGE, true, SourceType.USER_DEFINED);
        if (ret != null) f.setReturn(ret, regs(retRegs), SourceType.USER_DEFINED);
        println("typed " + f.getName() + " @ " + f.getEntryPoint());
    }

    static final String[] R4 = {"d0", "d1", "d2", "d3"};
    static final String[] R2 = {"d0", "d1"};
    static final String[] R1 = {"d0"};

    boolean apply(Function f) throws Exception {
        String n = f.getName();
        Object[][] none = {};
        if (n.contains("centeringAlong4axes6bounds5scale")) {
            sig(f, rect, R4, new Object[][]{{"axes", lng, "x0"}, {"bx", dbl, "d0"}, {"by", dbl, "d1"}, {"bw", dbl, "d2"}, {"bh", dbl, "d3"}, {"scale", dbl, "d4"}, {"sx", dbl, "d5"}, {"sy", dbl, "d6"}, {"sw", dbl, "d7"}, {"sh", dbl, 0}});
        } else if (n.contains("centeringAlong4axes2in")) {
            sig(f, rect, R4, new Object[][]{{"axes", lng, "x0"}, {"view", ptr, "x1"}, {"sx", dbl, "d0"}, {"sy", dbl, "d1"}, {"sw", dbl, "d2"}, {"sh", dbl, "d3"}});
        } else if (n.contains("applyingLayoutDirection2in6bounds")) {
            sig(f, rect, R4, new Object[][]{{"view", ptr, "x0"}, {"bx", dbl, "d0"}, {"by", dbl, "d1"}, {"bw", dbl, "d2"}, {"bh", dbl, "d3"}, {"boundsIsNil", lng, "x1"}, {"sx", dbl, "d4"}, {"sy", dbl, "d5"}, {"sw", dbl, "d6"}, {"sh", dbl, "d7"}});
        } else if (n.equals("FUN_100046b80")) {
            sig(f, rect, R4, new Object[][]{{"x", dbl, "d0"}, {"y", dbl, "d1"}, {"w", dbl, "d2"}, {"h", dbl, "d3"}, {"top", dbl, "d4"}, {"left", dbl, "d5"}, {"bottom", dbl, "d6"}, {"right", dbl, "d7"}});
        } else if (n.contains("UIEdgeInsetsV11MediaCoreUIE5edges5inset")) {
            sig(f, insets, R4, new Object[][]{{"edges", lng, "x0"}, {"inset", dbl, "d0"}});
        } else if (n.contains("CGSizeV14MusicUtilitiesE7uniform")) {
            sig(f, size, R2, new Object[][]{{"value", dbl, "d0"}});
        } else if (n.contains("untransformedFrameSo6CGRectVvg")) {
            sig(f, rect, R4, new Object[][]{{"self", ptr, "x20"}});
        } else if (n.contains("untransformedConvert_4from")) {
            sig(f, rect, R4, new Object[][]{{"rx", dbl, "d0"}, {"ry", dbl, "d1"}, {"rw", dbl, "d2"}, {"rh", dbl, "d3"}, {"from", ptr, "x0"}, {"self", ptr, "x20"}});
        } else if (n.contains("SafeAreaBarRegionsV4left")) {
            sig(f, rect, R4, new Object[][]{{"regions", ptr, "x0"}});
        } else if (n.equals("bounds") || n.equals("frame")) {
            sig(f, rect, R4, new Object[][]{{"self", ptr, "x0"}});
        } else if (n.equals("sizeThatFits:") || n.equals("sizeThatFits_")) {
            sig(f, size, R2, new Object[][]{{"self", ptr, "x0"}, {"w", dbl, "d0"}, {"h", dbl, "d1"}});
        } else if (n.startsWith("convertRect")) {
            sig(f, rect, R4, new Object[][]{{"self", ptr, "x0"}, {"rx", dbl, "d0"}, {"ry", dbl, "d1"}, {"rw", dbl, "d2"}, {"rh", dbl, "d3"}, {"space", ptr, "x2"}});
        } else if (n.equals("displayScale") || n.equals("ascender")) {
            sig(f, dbl, R1, new Object[][]{{"self", ptr, "x0"}});
        } else if (n.startsWith("_CGRectGet")) {
            sig(f, dbl, R1, new Object[][]{{"x", dbl, "d0"}, {"y", dbl, "d1"}, {"w", dbl, "d2"}, {"h", dbl, "d3"}});
        } else {
            return false;
        }
        return true;
    }

    @Override
    protected void run() throws Exception {
        String[] args = getScriptArgs();
        Address target = toAddr(args.length > 1 ? args[1] : "0x1001a27a8");
        File out = new File(args[0]);
        out.getParentFile().mkdirs();
        rect = struct("NPRect", "x", "y", "width", "height");
        size = struct("NPSize", "width", "height");
        insets = struct("NPInsets", "top", "left", "bottom", "right");
        Function fn = getFunctionAt(target);
        int tx = currentProgram.startTransaction("rect returns");
        try {
            Set<Function> seen = new HashSet<>();
            for (Function c : fn.getCalledFunctions(monitor)) {
                List<Function> chain = new ArrayList<>();
                chain.add(c);
                if (c.isThunk() && c.getThunkedFunction(true) != null) chain.add(c.getThunkedFunction(true));
                for (Function g : chain) {
                    if (!seen.add(g)) continue;
                    try { apply(g); } catch (Exception e) { println("skip " + g.getName() + ": " + e); }
                }
            }
            DecompInterface dec = new DecompInterface();
            dec.setOptions(new DecompileOptions());
            dec.toggleCCode(true);
            dec.openProgram(currentProgram);
            DecompileResults r = dec.decompileFunction(fn, 600, monitor);
            try (PrintWriter w = new PrintWriter(out, StandardCharsets.UTF_8)) {
                w.println("// " + fn.getName() + " @ " + fn.getEntryPoint() + " (CGRect returns typed by FixRectReturns.java)");
                w.println(r.decompileCompleted() ? r.getDecompiledFunction().getC() : "// failed: " + r.getErrorMessage());
            }
            try (PrintWriter w = new PrintWriter(new File(out.getPath() + ".s"), StandardCharsets.UTF_8)) {
                InstructionIterator it = currentProgram.getListing().getInstructions(fn.getBody(), true);
                while (it.hasNext()) {
                    Instruction i = it.next();
                    String extra = "";
                    for (Reference ref : i.getReferencesFrom()) {
                        if (ref.getReferenceType().isCall()) {
                            Function cf = getFunctionAt(ref.getToAddress());
                            extra = "  ; " + (cf != null ? cf.getName() : ref.getToAddress().toString());
                        }
                    }
                    w.println(i.getAddress() + "  " + i + extra);
                }
            }
            for (Function c : fn.getCalledFunctions(monitor)) {
                if (!c.getName().startsWith("FUN_") || c.getParentNamespace() == null || !c.getParentNamespace().getName().equals("objc_stub")) continue;
                InstructionIterator si = currentProgram.getListing().getInstructions(c.getBody(), true);
                while (si.hasNext()) {
                    Instruction i = si.next();
                    for (Reference ref : i.getReferencesFrom()) {
                        if (!ref.getReferenceType().isData() && !ref.getReferenceType().isRead()) continue;
                        try {
                            Address p = toAddr(getLong(ref.getToAddress()) & 0xffffffffffL);
                            Data d = getDataAt(p);
                            String sel = d != null && d.getValue() != null ? d.getValue().toString() : null;
                            if (sel == null) {
                                StringBuilder b = new StringBuilder();
                                for (int k = 0; k < 120; k++) { byte ch = getByte(p.add(k)); if (ch == 0) break; b.append((char) ch); }
                                sel = b.toString();
                            }
                            println("selector " + c.getName() + " = " + sel);
                        } catch (Exception e) { }
                    }
                }
            }
            println("wrote " + out);
        } finally {
            currentProgram.endTransaction(tx, true);
        }
    }
}
