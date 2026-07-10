class c_1700116_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700116_6;
    c_1700116_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z1z101xz101zxz101zx0zxxxx1011xzzzzzzzzxxxzzxxxzxxzzzzzxxxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
