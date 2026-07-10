class c_1700694_6;
    bit[0:0] csr_imm_sel = 1'h0;
    bit[0:0] imm_sel = 1'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (csr_imm_sel == imm_sel);
    }
endclass

program p_1700694_6;
    c_1700694_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzzx0z1zz1zz110x00zz0110z1111xx0xzzxxzxzzxzxxxxxxxxxzzxzxxxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
