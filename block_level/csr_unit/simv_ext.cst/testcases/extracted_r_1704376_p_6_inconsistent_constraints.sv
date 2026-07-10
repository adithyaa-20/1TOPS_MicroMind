class c_1704376_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704376_6;
    c_1704376_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x0x0010x111xz1x111z001xxzz011zxzzzxxzzzxxzzxzzzzzxxzzxzzzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
