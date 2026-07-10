class c_1704025_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704025_6;
    c_1704025_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xzzx10x0x1x0z110zxx01zx0x0z1xzxxxxxzzxzzxzzxzzzxxzxzxxxzzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
