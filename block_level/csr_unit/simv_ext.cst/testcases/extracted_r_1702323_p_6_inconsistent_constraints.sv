class c_1702323_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702323_6;
    c_1702323_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z010z1x1xxz1x1zxx0z111z1zx0x1001zzxxzxzxzzzxzzxxzzxxzzxxzxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
