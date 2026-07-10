class c_1702357_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702357_6;
    c_1702357_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzzxz100x0xx0011x0101zxx00zx10xzxxxzxxzzxxxxxzxzzzxxxxxxxzxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
