class c_1704987_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704987_6;
    c_1704987_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z110x0xxzx10z0xzxxxz0x0z1x0z111zzzxxzxxxzxzxzxxxxxzxzzxzzxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
