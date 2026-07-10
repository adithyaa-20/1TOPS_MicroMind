class c_1704485_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704485_6;
    c_1704485_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzxz11zzx11xx11x00xx00z1z00xz00zxzzzzxxxxxxxzxzxzxzxzzxxxzxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
