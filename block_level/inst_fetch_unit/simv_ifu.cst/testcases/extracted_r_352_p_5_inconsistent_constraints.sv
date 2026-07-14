class c_352_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_352_5;
    c_352_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01zzz1z0z1xz0z0xxzxxz11zzx11x0xxzzxxxzxzxzzzxxxxxzzzzxzxxxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
