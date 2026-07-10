class c_1702312_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702312_6;
    c_1702312_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11xx0x0x00zz01xx1xzz1z1z1x01010xxzxxzxzxxzzxxzzzzxzxzxxzzxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
