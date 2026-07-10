class c_1700754_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700754_6;
    c_1700754_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxxz1zxz1x0zz1z01z0xz000101z10xxxzxxzzzxxzzzzxxxzxxxxzzzxzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
