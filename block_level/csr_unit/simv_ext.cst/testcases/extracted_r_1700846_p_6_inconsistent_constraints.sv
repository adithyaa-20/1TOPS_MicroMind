class c_1700846_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700846_6;
    c_1700846_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01101x1z100xxx01zzz0z110x0xx0z0zxzzxzzzxzxzzxxzzxxxzzzxxzxzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
