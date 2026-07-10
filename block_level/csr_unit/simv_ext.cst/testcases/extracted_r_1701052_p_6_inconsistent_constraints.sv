class c_1701052_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701052_6;
    c_1701052_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z000z1zx10zz0x01z1x11111xx011z1xzxzxzxzzxzxzzzxzzzzxxxzxzzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
