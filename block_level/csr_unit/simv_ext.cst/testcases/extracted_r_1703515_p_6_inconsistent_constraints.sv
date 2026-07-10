class c_1703515_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703515_6;
    c_1703515_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1110xz101z1zx10x1xxxx0z00101z1z0xzzzxzxxzxzxzxzxxzzxxxzzxxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
