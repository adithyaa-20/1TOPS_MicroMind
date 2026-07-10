class c_1703017_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703017_6;
    c_1703017_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0xzxz00z0z0x10x0z1011z01xx00x10xzzzxxzxzxxxzzzzxxzxzxxzzzzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
