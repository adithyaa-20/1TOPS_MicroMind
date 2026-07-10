class c_1704917_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704917_6;
    c_1704917_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz0zz01zzx00xzxxzx0zzx10110x10x1xxzzzxzxzzxxxxzxzxxxzxxzzxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
