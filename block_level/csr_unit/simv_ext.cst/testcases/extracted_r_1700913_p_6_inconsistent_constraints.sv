class c_1700913_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700913_6;
    c_1700913_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1100xx101x1xxzx0x10xz111z1x000zzxxzxxxzzzzxxzzxzzzxzzzzzzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
