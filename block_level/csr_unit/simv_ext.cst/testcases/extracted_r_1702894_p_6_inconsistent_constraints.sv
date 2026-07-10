class c_1702894_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702894_6;
    c_1702894_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01xz0z01xzxz0100xx0x1z0zx110x0xxzxxzxxxxxzzxxxxxxzxxxzxxzxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
