class c_1702330_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702330_6;
    c_1702330_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x0z0zx0x1z01zz0z1x0x1zx101000z0xxxzxzzzxzzxzxxxxzzzzzzxzxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
