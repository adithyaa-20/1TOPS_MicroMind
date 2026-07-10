class c_1704062_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704062_6;
    c_1704062_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z00z0z10zxx0x0zx1xz01100xz100xzzzzzxxzzxxzxxzxxzxzxxxxxzxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
