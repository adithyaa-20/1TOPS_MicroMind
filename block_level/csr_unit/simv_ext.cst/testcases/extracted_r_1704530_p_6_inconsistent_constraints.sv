class c_1704530_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704530_6;
    c_1704530_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xz1xz01z11x0xx0x011z1z1zxzx1xx0xxzzxzzzxxxxzzzzxxzzzzxxzzzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
