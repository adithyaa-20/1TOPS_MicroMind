class c_1700802_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700802_6;
    c_1700802_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x11z11z1x00zzz0z11x1zxx0zxz0zxxzzzzzzzxxzzxxzxzzxxxxzzzzxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
