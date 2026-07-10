class c_1700475_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700475_6;
    c_1700475_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1zx0zxxxzx01xxx0x01x0x0xxz1zxxzzzzxzxxzxzxxxxxzzzzzzxxzxzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
