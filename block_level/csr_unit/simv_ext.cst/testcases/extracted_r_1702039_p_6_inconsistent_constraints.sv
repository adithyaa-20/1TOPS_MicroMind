class c_1702039_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702039_6;
    c_1702039_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z01x011010110z1zz1x11x1z0x111xzxzxzzzzxxzzzxzzzzxzxxzzzxxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
