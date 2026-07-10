class c_1702292_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702292_6;
    c_1702292_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0111zx1x0110z1z1z111x000z010z0x1zxxzxzzzxxxxzxxxxzzxxzzxxzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
