class c_1701585_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701585_6;
    c_1701585_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00zx0001xxz001x1xxx1x10z0zxx0x11xzzxzxzzzzzxzxxzzzzzxxxzxzzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
