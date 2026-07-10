class c_1700400_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700400_6;
    c_1700400_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x011xx1101xz0zzzx011z00x00zzx0x0xxzxzzzxxxxzzxxzxxxzxxxxzzzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
