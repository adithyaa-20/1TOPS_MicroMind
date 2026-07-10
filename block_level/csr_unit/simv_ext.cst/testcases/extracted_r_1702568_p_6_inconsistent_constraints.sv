class c_1702568_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702568_6;
    c_1702568_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x110z10x01xxz1000x0zzxx110z11x0xxzzxxzzzzxxzzxxzzzxzxzzxxzzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
