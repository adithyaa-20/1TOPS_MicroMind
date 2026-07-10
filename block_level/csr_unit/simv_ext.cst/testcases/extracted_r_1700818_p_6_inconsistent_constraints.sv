class c_1700818_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700818_6;
    c_1700818_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzz0z0x1zxz1z0zxz0x00z00xx111xxxxzxzxxzxzxzzxzzzzxxxzzxzzzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
