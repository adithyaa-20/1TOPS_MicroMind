class c_1704815_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704815_6;
    c_1704815_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x111101x0x0x11x1z111xzz1x0zzx1xxzzxxxxxzxxzzzzxxxxxxxzxxzzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
