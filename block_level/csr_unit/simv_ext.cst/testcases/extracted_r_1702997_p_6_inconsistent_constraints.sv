class c_1702997_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702997_6;
    c_1702997_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1zz10xxx0xz10zz01z1xz00xx01xxxxxxzzxxxxxxzzxzzzzxxxxzxzzzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
