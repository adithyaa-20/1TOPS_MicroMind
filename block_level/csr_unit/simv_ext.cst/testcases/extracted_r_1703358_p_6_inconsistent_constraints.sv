class c_1703358_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703358_6;
    c_1703358_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0xxz1zzz1zx1011z1z111110zx11x00zxzxzzxzxxzxzxzzxxxzzxxxzxxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
