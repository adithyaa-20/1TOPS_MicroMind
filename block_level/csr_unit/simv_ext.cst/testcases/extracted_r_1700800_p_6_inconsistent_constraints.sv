class c_1700800_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700800_6;
    c_1700800_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xzx110x1110z1zx0xz010xzz1x1z01xzzxxzzxzxxzxxxxxxxzzzxxxxxzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
