class c_108_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_108_5;
    c_108_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x1zx1zx000x010zx01zz001zxzz0xxzzxxzzzxxxzxzxxxxzzxzzxzzzxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
