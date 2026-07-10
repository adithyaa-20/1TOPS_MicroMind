class c_1703230_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703230_6;
    c_1703230_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10xxz10x0100x0zzz0zxxzxx0101z0zxxzzzxzzzzzxxxxxzzzzzxzzzzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
