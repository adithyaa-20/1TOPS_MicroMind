class c_1704105_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704105_6;
    c_1704105_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zz10x011xzz1x0z011xzx11111zzx0zxxxxzzzxxxxxzxxxxzzzxzzzzxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
