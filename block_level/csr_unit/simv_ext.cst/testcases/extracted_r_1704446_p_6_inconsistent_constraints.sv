class c_1704446_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704446_6;
    c_1704446_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00x0z11x0110z1x0xx1101x1x011010zzxxzxxxzzxzzzxxxzzxzzxzzzxxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
