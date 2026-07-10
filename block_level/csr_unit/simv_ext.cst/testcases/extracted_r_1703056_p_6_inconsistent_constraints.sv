class c_1703056_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703056_6;
    c_1703056_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z0x00zxx0x0010zz1zzz0xx00zz0zzxzxzxzxxxzzxzxxxxxzzxzzxxxxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
