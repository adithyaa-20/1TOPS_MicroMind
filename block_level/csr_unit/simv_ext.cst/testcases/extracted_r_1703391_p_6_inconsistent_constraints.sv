class c_1703391_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703391_6;
    c_1703391_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xxz0x01x1x0z0z101zz0x1xzz10z01xxxxxxxxzzzzzzzzxxzxxxzzzxzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
