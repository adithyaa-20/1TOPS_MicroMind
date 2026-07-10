class c_1700858_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700858_6;
    c_1700858_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1000x01z1z011xz0x1xzx01z1z1x1x1xxxxxxxxxxxzzzxzxzxzxxxxxxxxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
