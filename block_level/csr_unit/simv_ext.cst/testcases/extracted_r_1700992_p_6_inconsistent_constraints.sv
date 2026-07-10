class c_1700992_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700992_6;
    c_1700992_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01z0zzz1x01xz11x0x1zxzzz1xz0110zxzzxxzxxxzzxxzzzxzzzzxzzxzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
