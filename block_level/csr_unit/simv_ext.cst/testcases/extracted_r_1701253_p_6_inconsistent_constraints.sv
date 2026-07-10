class c_1701253_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701253_6;
    c_1701253_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1xz1xzxxx010110zzzzxxz0000x110xzxxxxzzzxxxzxxzzzxxzzzzzxxxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
