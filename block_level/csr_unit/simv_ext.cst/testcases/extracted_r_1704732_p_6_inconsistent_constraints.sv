class c_1704732_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704732_6;
    c_1704732_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x00x1z1zxz01z1010z0011xzz11x011zxzzzxxzxzzzzzzxxzxzxxxzxxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
