class c_1701320_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701320_6;
    c_1701320_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11xxx1zz10z11x11100x0zzx1zz0x1xzxzzxxxxzxzzzzzzzzzzxzxzxxzzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
