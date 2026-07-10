class c_1704261_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704261_6;
    c_1704261_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x1z01z01000xxx0111z100xzzx110zzzzzxzzxzzzxzzzxxxxzxzxzxzxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
