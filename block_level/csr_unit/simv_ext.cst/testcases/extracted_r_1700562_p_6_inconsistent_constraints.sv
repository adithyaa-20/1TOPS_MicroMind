class c_1700562_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700562_6;
    c_1700562_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1xxz1zx00101z0101xx0x1xzzz0xxxzxxzxzxxxxxxzzxxzzzzzxzxxzzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
