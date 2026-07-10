class c_1700993_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700993_6;
    c_1700993_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xzz1zz0z0z0z01111000x0111zxxx11xxxzzzxzxzzzxzxzxzxxxxxzzxxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
