class c_1703288_6;
    bit[0:0] csr_imm_sel = 1'h0;
    bit[0:0] imm_sel = 1'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (csr_imm_sel == imm_sel);
    }
endclass

program p_1703288_6;
    c_1703288_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1x1zzxx11xz001zz111xz00xzxxz0zzxxzxzzzzzxzxxxxxxzxxxzzxzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
