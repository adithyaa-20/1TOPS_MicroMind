class c_1703426_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703426_6;
    c_1703426_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1x1111zx0011011z1z1x01111zxz1zzzxxxzzxzxxzxzxzzzxzzzxxxzzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
