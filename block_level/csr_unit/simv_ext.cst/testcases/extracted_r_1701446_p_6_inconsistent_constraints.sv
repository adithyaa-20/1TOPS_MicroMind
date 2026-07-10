class c_1701446_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701446_6;
    c_1701446_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0001zz1zzz1xz11z1xx0z11101x01100zzzzzzxxxzzzzxxzzzzzzxzzzxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
