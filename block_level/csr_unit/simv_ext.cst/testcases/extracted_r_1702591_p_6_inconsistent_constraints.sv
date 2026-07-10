class c_1702591_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702591_6;
    c_1702591_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0x000zzzxx10xx0100x1xzz1xxxx1zxxzxzxxxzzzzxxzxxzzxxzxxxxxzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
