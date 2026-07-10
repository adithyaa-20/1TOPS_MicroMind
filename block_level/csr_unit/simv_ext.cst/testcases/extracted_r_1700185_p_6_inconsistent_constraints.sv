class c_1700185_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700185_6;
    c_1700185_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0110z10zzz1zz0z0x111010zxxxzxzxxzzzxzxzxzxxxzzzzxxxxxxzxzzxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
