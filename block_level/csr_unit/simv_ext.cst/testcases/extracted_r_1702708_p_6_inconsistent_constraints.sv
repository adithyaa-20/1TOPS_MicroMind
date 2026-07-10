class c_1702708_6;
    bit[0:0] csr_imm_sel = 1'h0;
    bit[0:0] imm_sel = 1'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (csr_imm_sel == imm_sel);
    }
endclass

program p_1702708_6;
    c_1702708_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx0x1z1x1z1x101x1zzz01z11011zz1xzxzxxzxxzzzxxxzzxxzzxxxxxzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
