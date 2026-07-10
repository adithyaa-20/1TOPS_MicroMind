class c_1700747_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700747_6;
    c_1700747_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x0zx00z1x01zzxx011zzz1x0z00z100zzxxxxzzxzxzxxxzzxxxxxzxzzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
