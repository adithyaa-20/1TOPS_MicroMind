class c_1701490_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701490_6;
    c_1701490_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz10zxz0zzz00z00xx1110x1zx011zzxxzzxxzzzzxxxxxxxzzxxxzzxxxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
