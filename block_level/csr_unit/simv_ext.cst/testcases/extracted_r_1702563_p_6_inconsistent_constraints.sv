class c_1702563_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702563_6;
    c_1702563_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zz1xz00x10z00z0x00z0x10x1zxxz10xxzxxxxxzzzzxzxzxxzzxxxzxxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
