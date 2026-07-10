class c_1702016_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702016_6;
    c_1702016_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x011x11z0z10x1x11x0xzz1zz11x01xxzxxxzxzzxzzxxzxzzxzzxzzzxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
