class c_1702802_6;
    bit[0:0] csr_imm_sel = 1'h0;
    bit[0:0] imm_sel = 1'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (csr_imm_sel == imm_sel);
    }
endclass

program p_1702802_6;
    c_1702802_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz0z1x1xxz1001z01zzzz1xzzz0z00z0xzxzxzzxxzxzxxzxxxzzxzxxxzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
