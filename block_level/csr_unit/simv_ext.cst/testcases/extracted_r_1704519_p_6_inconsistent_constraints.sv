class c_1704519_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704519_6;
    c_1704519_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11zzzx1z111xx0x0x1zz01z1xxz1z1xzzzzzxxxzxxxxxzxxzxxxzxzzxzzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
