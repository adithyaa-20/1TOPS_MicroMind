class c_1704394_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704394_6;
    c_1704394_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzz00xxx1xxx1xxxzxxz0zx0010x10xxxzxxxxxxxzzzxzzxxzzzxzxzzzxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
