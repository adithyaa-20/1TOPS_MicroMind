class c_1702541_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702541_6;
    c_1702541_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xzzzxx1z01100z1100z0xxxxz01z11zxxxxxzxxxxzxxzzxzxxxzzzzxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
