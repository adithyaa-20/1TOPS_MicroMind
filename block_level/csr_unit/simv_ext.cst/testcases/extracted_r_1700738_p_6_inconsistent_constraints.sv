class c_1700738_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700738_6;
    c_1700738_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "000zx00z00x000xz0xxz00z1zx11x1x1xzzxzxzxzxzxxzxzxxzxxxzxxzzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
