class c_1703018_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703018_6;
    c_1703018_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x1z1xx10zz11xz0x0xxxxx0zzz0x111zzxzzxzzzzzzxxxzzzxzxzzxxzxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
