class c_1700097_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700097_6;
    c_1700097_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xzxzx1z00000x01z0z0x1z1010z0xzzzxzzzzzxzzzzxzzzzzxzxzxzxzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
