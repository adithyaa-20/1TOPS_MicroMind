class c_1704005_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704005_6;
    c_1704005_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1010xx1z0zx1xxx1x0x111x110xx1x0xzzzxxxzxzzzxzxzzxxzxzzxxzxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
