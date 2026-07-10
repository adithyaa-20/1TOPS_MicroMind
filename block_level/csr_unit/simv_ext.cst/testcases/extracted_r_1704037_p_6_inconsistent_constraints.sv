class c_1704037_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704037_6;
    c_1704037_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z101zx00z1xz01111z1zxzz01xxxx0xxxxzxxxzxxxzxzxzxzzxzxzzzzxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
