class c_1702945_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702945_6;
    c_1702945_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x010x0xxx1x0xzxz0xz11x0001110x0zzzxxzxzxzzzzxxxxxxxzzzxzxxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
