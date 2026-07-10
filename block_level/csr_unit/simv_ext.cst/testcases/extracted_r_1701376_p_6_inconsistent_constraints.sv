class c_1701376_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701376_6;
    c_1701376_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "000zzz0xzz1x00z00zzxzzxxxzz10010xxxzxxzzzzzzzzxzxxzxxxxxxxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
