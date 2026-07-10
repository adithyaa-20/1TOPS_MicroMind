class c_1703549_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703549_6;
    c_1703549_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z11zx1z01111xzx1x111zxx0100x01zxxzxxzzxxxzzxxxxxxxzzxzzzzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
