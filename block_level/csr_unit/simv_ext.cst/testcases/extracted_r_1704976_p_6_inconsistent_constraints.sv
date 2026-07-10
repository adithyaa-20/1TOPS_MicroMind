class c_1704976_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704976_6;
    c_1704976_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z111xz10001x0100z10x0zx1xz0z0111xzxxxzxxxxzzxxzzxxzxxxzxzzzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
