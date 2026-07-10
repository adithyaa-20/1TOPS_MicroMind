class c_1700187_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700187_6;
    c_1700187_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x1x01z10x01xzx0x11z0x00zx11z00xxxxzxzzxxxxzxxzzzxzzzzzzxxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
