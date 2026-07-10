class c_1701313_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701313_6;
    c_1701313_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xxzxxx00z1xz001zx111zx10zx010xxzzxzxxxzzxxzzxzzxxxxxxxxzzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
