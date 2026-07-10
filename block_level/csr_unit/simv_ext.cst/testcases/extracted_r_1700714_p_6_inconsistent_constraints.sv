class c_1700714_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700714_6;
    c_1700714_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxx0101z01011x10zzz10x010x0x01zzzxzxxzxzxxzzxxxzxxzxzzzzzxxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
