class c_1701593_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701593_6;
    c_1701593_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx0xz1010z11001z0xz1zzz11zx10zxxxzxzzzxzzzxzzzzxxxxxxzzxxxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
