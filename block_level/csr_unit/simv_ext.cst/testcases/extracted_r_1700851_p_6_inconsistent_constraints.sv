class c_1700851_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700851_6;
    c_1700851_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxzxz00z10xx0000zx0z010xz011zz1xzzzxxzzxxxzxxxxxxxxzzxxzxzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
