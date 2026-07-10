class c_1704548_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704548_6;
    c_1704548_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10x10zz11zxzzz10zz00xx100x0z0z11xxxxzzzzxzxzxxxxxxzzzxxxxzzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
