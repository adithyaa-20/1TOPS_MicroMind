class c_1701046_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701046_6;
    c_1701046_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z10z0zx1x01110xzzzx1xz001xzxx1xxxzxxxxzxzzxxxxxxzzzxzzzzxzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
