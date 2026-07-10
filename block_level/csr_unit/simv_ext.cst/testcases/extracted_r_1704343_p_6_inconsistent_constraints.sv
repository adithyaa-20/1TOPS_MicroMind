class c_1704343_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704343_6;
    c_1704343_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xzxx0z1xz0z111xx011zzxxz0x010zzxzzzzxxzxxzzxxzzxzzxxzxzzzxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
