class c_1703235_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703235_6;
    c_1703235_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1xzxx010zxz1010x0x11101xzxxx0zxxzxzxxxxxxxzzxzxzzxzxzxzzxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
