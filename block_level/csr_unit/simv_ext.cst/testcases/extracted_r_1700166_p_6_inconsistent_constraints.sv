class c_1700166_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700166_6;
    c_1700166_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1101001xzzx010101z0z0xzzxzzz1x0zzzzxxzxxxzxxxxxxxxzzxzzxzzxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
