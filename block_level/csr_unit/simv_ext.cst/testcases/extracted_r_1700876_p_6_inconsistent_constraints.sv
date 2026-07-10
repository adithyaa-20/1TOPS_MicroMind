class c_1700876_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700876_6;
    c_1700876_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z111z1z0110xxzxzzz101zx0zx011x0zxzzzxxzxxxzxxzzxxxxxxxzxzzxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
