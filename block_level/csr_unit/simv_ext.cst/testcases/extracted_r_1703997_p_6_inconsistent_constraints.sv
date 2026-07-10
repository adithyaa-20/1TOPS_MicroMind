class c_1703997_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703997_6;
    c_1703997_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzx001z110z111z1xzzxx1xzzxxzx11xxxzxzxxzxzxxxxzxzzxxxxxzxzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
