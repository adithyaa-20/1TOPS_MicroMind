class c_1700660_6;
    bit[0:0] csr_imm_sel = 1'h0;
    bit[0:0] imm_sel = 1'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (csr_imm_sel == imm_sel);
    }
endclass

program p_1700660_6;
    c_1700660_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzxzx1z0xzzx00z0x1x11x0x0z1xz10zxxzxzxxzxzzxzzxzxzxxxzxzxxzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
