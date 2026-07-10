class c_1703910_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703910_6;
    c_1703910_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01zx1x0000z11xzzzxz011zx11z0x1zzzxxzzxxxzzxxzzxzzxxzxzxzxxzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
