class c_1703413_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703413_6;
    c_1703413_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10100x1x01zz011zzzxz0zzxxx0zzzxxxxzzxzzxzxzxzxzxzzxxxzxzxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
