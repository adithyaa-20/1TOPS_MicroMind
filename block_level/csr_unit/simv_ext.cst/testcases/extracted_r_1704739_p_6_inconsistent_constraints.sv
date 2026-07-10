class c_1704739_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704739_6;
    c_1704739_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10011xz0xxz0xz1010xxxzz0011xzxxzxzzzxxzxzxxxzzxxzzxxzxzzzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
