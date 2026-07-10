class c_1702984_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702984_6;
    c_1702984_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1110zx10x100zz010z01xz10z111z0zzzxxxzzzxxxzxxzxzzzzxxzzxxzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
