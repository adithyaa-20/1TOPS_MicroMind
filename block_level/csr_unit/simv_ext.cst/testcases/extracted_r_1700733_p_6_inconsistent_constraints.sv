class c_1700733_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700733_6;
    c_1700733_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxzz01x001z011x1z00z110z11zzx10xzzzxxxxxxxxzzzzzzzxxxxxxxxxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
