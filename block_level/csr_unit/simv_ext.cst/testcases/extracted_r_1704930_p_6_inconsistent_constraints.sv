class c_1704930_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704930_6;
    c_1704930_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xx11zxz10x11z11x1zxxz0z1z1100zxxxxxxxzxzzzxzzxxxxxzzxzzxzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
