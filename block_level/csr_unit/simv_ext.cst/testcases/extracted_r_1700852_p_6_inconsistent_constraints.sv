class c_1700852_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700852_6;
    c_1700852_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11000zzz0x00xxx001xz0xzzz011x0x1zzzzxxxxxxxzzzxzxxxzzxzzxxxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
