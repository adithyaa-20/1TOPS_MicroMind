class c_1703082_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703082_6;
    c_1703082_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzzz1xxx0001zx0xzx010xxz1z1z11zxxzxzxzxzxxzzxzzxzxxxxzzzzxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
