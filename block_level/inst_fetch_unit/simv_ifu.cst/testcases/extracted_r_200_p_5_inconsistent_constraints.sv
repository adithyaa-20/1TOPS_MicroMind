class c_200_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_200_5;
    c_200_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0zzz00x1xzx0z10xz0110xx011x011xxzzxzzxzxzxzxzzzzxzzxzzzzzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
