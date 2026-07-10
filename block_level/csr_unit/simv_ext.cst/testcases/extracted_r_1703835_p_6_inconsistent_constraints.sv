class c_1703835_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703835_6;
    c_1703835_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zz0xxz1z0xx0011x1z1110xz00xxz1xxzxzxzzxxzzzzzzzxxzzzxxxxxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
