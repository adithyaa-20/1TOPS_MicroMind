class c_1701261_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701261_6;
    c_1701261_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z0xz1x00xzzxxzx0z0x01z1zxx1x110xxzzxxzxzxzzzxxxzxzzzxxxxxzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
