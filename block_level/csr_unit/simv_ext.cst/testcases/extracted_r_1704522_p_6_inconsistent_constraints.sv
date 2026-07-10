class c_1704522_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704522_6;
    c_1704522_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "110z0xxzz101z0110xzz0zxz1xz1z1x0zxzzzzxzxzzxxxxxxxzxzxzxzzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
