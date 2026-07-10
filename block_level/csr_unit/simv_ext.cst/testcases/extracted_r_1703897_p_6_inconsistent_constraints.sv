class c_1703897_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703897_6;
    c_1703897_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10xx0zz10zxxzxxz0zz1xz11001x1x00xzxzxzzzxxzxzxzzzxzzzzzzzxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
